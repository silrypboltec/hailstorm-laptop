{
  imports = [
    ./puppy.nix
    ./grok.nix
    ./temp.nix
  ];
  users = {
    groups = {
      bot = {};
    };
  };
}
