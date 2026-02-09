CREATE TABLE [dbo].[VeteranDisclosureAtSubmissionChecklist] (
    [VeteranDisclosureAtSubmissionChecklistID] INT              IDENTITY (1, 1) NOT NULL,
    [SubmissionConfirmationChecklistTxnID]     INT              NOT NULL,
    [VeteranDisclosureID]                      INT              NOT NULL,
    [VeteranStatusID]                          INT              NULL,
    [CompanyID]                                INT              NOT NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranDisclosureAtSubmissionChkl] PRIMARY KEY CLUSTERED ([VeteranDisclosureAtSubmissionChecklistID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_VeteranDisclosureAtSubmissionChecklist_SubmissionConfirmationChecklistTxn] FOREIGN KEY ([SubmissionConfirmationChecklistTxnID]) REFERENCES [dbo].[SubmissionConfirmationChecklistTxn] ([SubmissionConfirmationChecklistTxnID]),
    CONSTRAINT [FK_VeteranDisclosureAtSubmissionChecklist_VeteranDisclosureMaster] FOREIGN KEY ([VeteranDisclosureID]) REFERENCES [dbo].[VeteranDisclosureMaster] ([VeteranDisclosureID]),
    CONSTRAINT [FK_VeteranDisclosureAtSubmissionChecklist_VeteranStatusMaster] FOREIGN KEY ([VeteranStatusID]) REFERENCES [dbo].[VeteranStatusMaster] ([VeteranStatusID])
);


GO

