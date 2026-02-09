CREATE TABLE [dbo].[InterviewTemplateVariableMaster] (
    [InterviewTemplateVariableID] INT              IDENTITY (1, 1) NOT NULL,
    [TemplateVariableText]        VARCHAR (150)    NOT NULL,
    [TemplateVariableValue]       VARCHAR (150)    NOT NULL,
    [CompanyID]                   TINYINT          NOT NULL,
    [TemplateType]                INT              DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewTemplateVariableMaster] PRIMARY KEY CLUSTERED ([InterviewTemplateVariableID] ASC) WITH (FILLFACTOR = 90)
);


GO

