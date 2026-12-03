function modelFile = re650_assert_model_source(model)
%RE650_ASSERT_MODEL_SOURCE Protect against same-name models in another folder.
root = fileparts(fileparts(mfilename('fullpath')));
if strcmp(model, 'RE650_Acceleration')
    expected = fullfile(root, 'models', [model '.slx']);
else
    expected = fullfile(root, 'models', 'examples', [model '.slx']);
end
assert(isfile(expected), 'RE650Project:MissingModel', 'Missing model: %s', expected);
modelFile = which([model '.slx']);
assert(~isempty(modelFile), 'RE650Project:Path', ...
    'Open this project with open_re650_project before running the models.');
assert(sameFile(modelFile, expected), 'RE650Project:WrongPath', ...
    'The MATLAB path resolves %s outside this project. Open this copy in a fresh session.', model);
if bdIsLoaded(model)
    assert(sameFile(get_param(model, 'FileName'), expected), 'RE650Project:NameCollision', ...
        ['A model named %s from another folder is already loaded. Resolve its ' ...
         'unsaved work and close it, or use a fresh MATLAB session.'], model);
    assert(strcmp(get_param(model, 'Dirty'), 'off'), 'RE650Project:UnsavedModel', ...
        'The model has unsaved changes. Save or resolve them before freezing a comparison.');
end
end

function value = sameFile(left, right)
value = strcmp(char(java.io.File(char(left)).getCanonicalPath()), ...
               char(java.io.File(char(right)).getCanonicalPath()));
end
