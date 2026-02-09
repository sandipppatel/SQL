CREATE TABLE [dbo].[CandidateProgramStatusTxn] (
    [CandidateProgramStatusTxnID]    INT           IDENTITY (1, 1) NOT NULL,
    [CandidateProgramStatusMasterID] INT           NOT NULL,
    [CandidateID]                    INT           NOT NULL,
    [StatusDate]                     DATETIME      NOT NULL,
    [Comment]                        VARCHAR (MAX) NULL,
    [IsActive]                       BIT           CONSTRAINT [DF_CandidateProgramStatusTxn_IsActive] DEFAULT ((0)) NOT NULL,
    [CreatedDate]                    DATETIME      CONSTRAINT [DF_CandidateProgramStatusTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                      INT           NOT NULL,
    [UpdatedDate]                    DATETIME      NULL,
    [UpdatedBy]                      INT           NULL,
    CONSTRAINT [PK_CandidateProgramStatusTxn] PRIMARY KEY CLUSTERED ([CandidateProgramStatusTxnID] ASC)
);


GO

