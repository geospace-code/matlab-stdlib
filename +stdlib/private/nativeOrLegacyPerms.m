function b = nativeOrLegacyPerms()

if isMATLABReleaseOlderThan('R2025a')
  b = 'legacy';
else
  b = 'native';
end

end
