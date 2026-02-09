CREATE TABLE [dbo].[CaseManagementValidationRule] (
    [ControlValidationRuleID] SMALLINT       IDENTITY (1, 1) NOT NULL,
    [Name]                    NVARCHAR (20)  NOT NULL,
    [Rule]                    NVARCHAR (100) NOT NULL,
    CONSTRAINT [PK_CaseManagementValidationRule_1] PRIMARY KEY CLUSTERED ([ControlValidationRuleID] ASC) WITH (FILLFACTOR = 90)
);


GO

