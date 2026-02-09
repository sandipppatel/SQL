CREATE ROLE [DataReadOnly]
    AUTHORIZATION [dbo];


GO

ALTER ROLE [DataReadOnly] ADD MEMBER [SmartAgent];


GO

