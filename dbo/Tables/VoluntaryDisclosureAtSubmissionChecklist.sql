CREATE TABLE [dbo].[VoluntaryDisclosureAtSubmissionChecklist] (
    [VoluntaryDisclosureAtSubmissionChecklistID] INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID]       INT              NOT NULL,
    [DisabilityID]                               INT              NULL,
    [SupportContactName]                         VARCHAR (50)     NULL,
    [SupportContactPhone]                        VARCHAR (20)     NULL,
    [Relationship]                               VARCHAR (50)     NULL,
    [SupportContactEmail]                        VARCHAR (255)    NULL,
    [IsAuthorizeToDiscuss]                       BIT              NOT NULL,
    [CompanyID]                                  INT              NOT NULL,
    [LinkID]                                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VoluntaryDisclosureAtSubmissionChecklist] PRIMARY KEY CLUSTERED ([VoluntaryDisclosureAtSubmissionChecklistID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_VoluntaryDisclosureAtSubmissionChecklist_DisabilityMaster] FOREIGN KEY ([DisabilityID]) REFERENCES [dbo].[DisabilityMaster] ([DisabilityID]),
    CONSTRAINT [FK_VoluntaryDisclosureAtSubmissionChecklist_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID])
);


GO

