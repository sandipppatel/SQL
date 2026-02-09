CREATE TABLE [dbo].[CandidateReferenceRequest] (
    [CandidateReferenceRequestID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NOT NULL,
    [RequirementID]               INT              NOT NULL,
    [RequestedBy]                 INT              NOT NULL,
    [RequestedDate]               DATETIME         NOT NULL,
    [ApprovedBy]                  INT              NULL,
    [ApprovedDate]                DATETIME         NULL,
    [CompanyID]                   TINYINT          NOT NULL,
    [RequestStatus]               INT              NOT NULL,
    [Comment]                     VARCHAR (500)    NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateReferenceRequestID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateReferenceRequest_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateReferenceRequest_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_CandidateReferenceRequest_UserMaster] FOREIGN KEY ([RequestedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_CandidateReferenceRequest_UserMaster_Approver] FOREIGN KEY ([ApprovedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

