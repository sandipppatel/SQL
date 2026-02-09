CREATE TABLE [dbo].[ControlValidationRuleMaster] (
    [ControlValidationRuleMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                          NVARCHAR (20)    NOT NULL,
    [Rule]                          NVARCHAR (MAX)   NULL,
    [ErrorMessage]                  NVARCHAR (100)   NULL,
    [CompanyID]                     TINYINT          NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ValidationRule] PRIMARY KEY CLUSTERED ([ControlValidationRuleMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

