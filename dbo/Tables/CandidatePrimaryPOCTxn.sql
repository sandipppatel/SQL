CREATE TABLE [dbo].[CandidatePrimaryPOCTxn] (
    [CandidatePrimaryPOCTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [PrimaryPOCUserID]         INT              NOT NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO

