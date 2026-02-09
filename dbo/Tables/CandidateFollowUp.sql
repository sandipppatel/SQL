CREATE TABLE [dbo].[CandidateFollowUp] (
    [FollowUpID]     INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]    INT              NOT NULL,
    [FollowUpTypeID] INT              NOT NULL,
    [IsFollowUp]     BIT              NULL,
    [Comment]        VARCHAR (MAX)    NULL,
    [CreatedBy]      INT              NOT NULL,
    [CreatedDate]    DATETIME         NOT NULL,
    [ModifiedBy]     INT              NULL,
    [ModifiedDate]   DATETIME         NULL,
    [CompanyID]      TINYINT          NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateFollowUp] PRIMARY KEY CLUSTERED ([FollowUpID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateFollowUp_FollowUpTypeMaster] FOREIGN KEY ([FollowUpTypeID]) REFERENCES [dbo].[FollowUpTypeMaster] ([FollowUpTypeID]),
    CONSTRAINT [FK_CandidateFollowUp_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateFollowUp_SelectionID_FollowUpTypeID_CompanyID]
    ON [dbo].[CandidateFollowUp]([SelectionID] ASC, [FollowUpTypeID] ASC, [CompanyID] ASC)
    INCLUDE([FollowUpID], [IsFollowUp], [Comment]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

