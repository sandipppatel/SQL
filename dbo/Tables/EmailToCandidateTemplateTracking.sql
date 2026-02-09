CREATE TABLE [dbo].[EmailToCandidateTemplateTracking] (
    [EmailToCandidateTemplateTrackingID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]                      INT              NOT NULL,
    [CandidateID]                        INT              NOT NULL,
    [EmailToCandidateTemplateTxnID]      INT              NOT NULL,
    [ClickActionName]                    VARCHAR (50)     NULL,
    [CreatedBy]                          INT              NULL,
    [CreatedDate]                        DATETIME         NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateTemplateTrackingID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToCandidateTemplateTracking_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_EmailToCandidateTemplateTracking_EmailToCandidateTemplateTxn] FOREIGN KEY ([EmailToCandidateTemplateTxnID]) REFERENCES [dbo].[EmailToCandidateTemplateTxn] ([EmailToCandidateTemplateTxnID]),
    CONSTRAINT [FK_EmailToCandidateTemplateTracking_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

