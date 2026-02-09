CREATE TABLE [dbo].[EmailToCandidateTemplateTxn] (
    [EmailToCandidateTemplateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailToCandidateID]            INT              NOT NULL,
    [TemplateTableTypeID]           INT              NOT NULL,
    [TemplateTableTypeMasterID]     INT              NOT NULL,
    [CompanyID]                     INT              DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateTemplateTxnID] ASC) WITH (FILLFACTOR = 85),
    FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]),
    FOREIGN KEY ([TemplateTableTypeID]) REFERENCES [dbo].[TemplateTableType] ([TemplateTableTypeID])
);


GO

