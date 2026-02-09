CREATE TABLE [dbo].[ClientResumeTemplate] (
    [ResumeTemplateID]   INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]           INT              NOT NULL,
    [ResumeTemplateText] VARCHAR (MAX)    NOT NULL,
    [CompanyID]          TINYINT          NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientResumeTemplate] PRIMARY KEY CLUSTERED ([ResumeTemplateID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientResumeTemplate_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

