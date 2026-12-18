%% ISINTERACTIVE tell if graphical desktop is being used
%
% 'matlab -nodesktop' mode outputs false.
%
% * get(0,'ScreenSize') often isn't reliable anymore, it will show a display
% size on HPC for example, maybe due to Xvfb or such.
% Nowadays (R2025a+) one can make plots without Java enabled -nojvm too.


function g = isinteractive()

if ~isMATLABReleaseOlderThan('R2026b')
  g = desktop('inuse');
else
  % https://github.com/matlab/matlab-agentic-toolkit/blob/main/skills-catalog/matlab-core/matlab-debug-code/SKILL.md#2-gather-information-via-matlab
  g = desktop('-inuse');

  % https://www.mathworks.com/help/slrequirements/ug/define-custom-document-interface-for-direct-linking-to-requirements.html#mw_3409aec4-fabf-4257-952b-aeabe41f3b44
  % matlab.desktop.editor.isEditorAvailable is present in our supported MATLAB versions
  % g = matlab.desktop.editor.isEditorAvailable();

  % feature('showFigureWindows') is true in matlab -batch by default
end

end
