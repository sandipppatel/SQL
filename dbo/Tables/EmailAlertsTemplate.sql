CREATE TABLE [dbo].[EmailAlertsTemplate] (
    [EmailAlertsID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailAlertText] VARCHAR (MAX)    NOT NULL,
    [EmailAlertType] INT              NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_EmailAlertsTemplate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailAlertsTemplate] PRIMARY KEY CLUSTERED ([EmailAlertsID] ASC) WITH (FILLFACTOR = 90)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-New Requirement Entered,2-New Candidate Entered', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'EmailAlertsTemplate', @level2type = N'COLUMN', @level2name = N'EmailAlertType';


GO

