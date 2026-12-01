{
  config,
  lib,
  utils,
  ...
}:
let
  isBind = fs: lib.elem "bind" fs.options;
  isZfs = fs: fs.fsType == "zfs";
  isSpecial =
    fs:
    lib.elem fs.fsType [
      "proc"
      "sysfs"
      "tmpfs"
      "ramfs"
      "devtmpfs"
      "devpts"
    ];
  isPseudo = fs: lib.elem fs.fsType [ "luks" "lvm" ];
  needsWaitDev =
    fs: !(isBind fs) && !(isSpecial fs) && !(isZfs fs) && fs.device != null && lib.hasPrefix "/" fs.device;
  poolOf = fs: lib.head (lib.splitString "/" fs.device);
  pathIsPrefix = a: b: a == b || a == "/" || lib.hasPrefix (a + "/") b;
  mountable = lib.filter (fs: fs.neededForBoot && !(isPseudo fs)) (lib.attrValues config.fileSystems);
  parentPaths = fs: fs.depends ++ lib.optional (isBind fs) fs.device;
  parentConditions =
    fs:
    let
      isParent =
        p:
        p.mountPoint != fs.mountPoint
        && (pathIsPrefix p.mountPoint fs.mountPoint || lib.any (pathIsPrefix p.mountPoint) (parentPaths fs));
    in
    map (p: "task/mount-${utils.escapePath p.mountPoint}/success") (lib.filter isParent mountable);
  readinessConditions =
    fs:
    if isZfs fs then
      [ "task/zpool-import-${utils.escapePath (poolOf fs)}/success" ]
    else if needsWaitDev fs then
      [ "task/wait-dev-${utils.escapePath fs.mountPoint}/success" ]
    else
      [ ];
  names = map (fs: utils.escapePath fs.mountPoint) mountable;
  waitDevs = lib.filter (fs: needsWaitDev fs && (fs.neededForBoot || isPseudo fs)) (
    lib.attrValues config.fileSystems
  );
  waitDevName = fs: utils.escapePath (if isPseudo fs then fs.device else fs.mountPoint);
in
{
  config = {
    boot.initrd.finit.tasks = lib.mkMerge [
      (lib.genAttrs' waitDevs (
        fs:
        lib.nameValuePair "wait-dev-${waitDevName fs}" {
          script = ''
            i=0
            while [ "$i" -lt 90 ]; do
              if [ -e "${fs.device}" ]; then
                exit 0
              fi
              i=$((i + 1))
              sleep 1
            done
            exit 1
          '';
        }
      ))
      (lib.genAttrs' mountable (
        fs:
        lib.nameValuePair "mount-${utils.escapePath fs.mountPoint}" {
          conditions = readinessConditions fs ++ parentConditions fs;
          script =
            let
              targetRoot = "/sysroot";
              opts = lib.concatStringsSep "," fs.options;
              optArg = if opts != "" then "-o ${opts}" else "";
            in
            if isBind fs then
              ''
                mkdir -p "${targetRoot}${fs.mountPoint}"
                mount --bind ${optArg} "${targetRoot}${fs.device}" "${targetRoot}${fs.mountPoint}"
              ''
            else
              ''
                mkdir -p "${targetRoot}${fs.mountPoint}"
                mount -t ${fs.fsType} ${optArg} "${fs.device}" "${targetRoot}${fs.mountPoint}"
              '';
        }
      ))
    ];
    assertions = [
      {
        assertion = lib.length names == lib.length (lib.unique names);
        message = "boot.initrd: neededForBoot filesystems collide after escaping to finit stanza names";
      }
    ];
  };
}
