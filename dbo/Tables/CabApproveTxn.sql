CREATE TABLE [dbo].[CabApproveTxn] (
    [CabApproveTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]          INT              NOT NULL,
    [RiskAnalysisID]  INT              NOT NULL,
    [IsApproved]      BIT              CONSTRAINT [DF_CabApproveTxn_IsApproved] DEFAULT ((0)) NOT NULL,
    [IsDisApprove]    BIT              CONSTRAINT [DF_CabApproveTxn_IsDisApprove] DEFAULT ((0)) NOT NULL,
    [IsTBD]           BIT              CONSTRAINT [DF_CabApproveTxn_IsTBD] DEFAULT ((0)) NOT NULL,
    [IsNotPresent]    BIT              CONSTRAINT [DF_CabApproveTxn_IsNotPresent] DEFAULT ((0)) NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_CabApproveTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CabApproveTxn] PRIMARY KEY CLUSTERED ([CabApproveTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FN_CabApproveTxn_RiskAnalysis] FOREIGN KEY ([RiskAnalysisID]) REFERENCES [dbo].[RiskAnalysis] ([RiskAnalyisID]),
    CONSTRAINT [FN_CabApproveTxn_UserMastert] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

