CREATE TABLE [dbo].[CaseManagementControlValidationRule] (
    [ControlValidationRuleID] SMALLINT       IDENTITY (1, 1) NOT NULL,
    [Name]                    NVARCHAR (20)  NOT NULL,
    [Rule]                    NVARCHAR (MAX) NULL,
    [ErrorMessage]            NVARCHAR (100) NULL,
    CONSTRAINT [PK_CaseManagementValidationRule] PRIMARY KEY CLUSTERED ([ControlValidationRuleID] ASC) WITH (FILLFACTOR = 90)
);


GO

