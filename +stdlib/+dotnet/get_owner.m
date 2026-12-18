%% DOTNET.GET_OWNER get the owner of a filepath

function o = get_owner(file)

% This is not yet possible with .NET on Unix.
% It would require Pinvoke or external Mono.Unix

if isfolder(file)
  info = System.IO.DirectoryInfo(file);
elseif isfile(file)
  info = System.IO.FileInfo(file);
else
  error('Path does not exist: %s', file);
end

fsec = System.IO.FileSystemAclExtensions.GetAccessControl(info);

ntAccountType = System.Type.GetType('System.Security.Principal.NTAccount, System.Security.Principal.Windows');
owner = fsec.GetOwner(ntAccountType);

o = char(owner.ToString());

end
