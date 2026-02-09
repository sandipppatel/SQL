CREATE TABLE [dbo].[CandidateEmailValidationTxn] (
    [CandidateEmailValidationID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]                INT            NOT NULL,
    [ZeroBounceStatusID]         INT            NULL,
    [ZeroBounceSubStatus]        NVARCHAR (100) NULL,
    [ZeroBounceQualityScore]     DECIMAL (5, 2) NULL,
    [CreatedDate]                DATETIME       DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                  NVARCHAR (50)  NULL,
    [ModifiedDate]               DATETIME       NULL,
    [ModifiedBy]                 NVARCHAR (50)  NULL,
    PRIMARY KEY CLUSTERED ([CandidateEmailValidationID] ASC),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([ZeroBounceStatusID]) REFERENCES [dbo].[ZeroBounceStatusMaster] ([ZeroBounceStatusID])
);


GO

