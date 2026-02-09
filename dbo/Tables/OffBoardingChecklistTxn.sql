CREATE TABLE [dbo].[OffBoardingChecklistTxn] (
    [OffBoardingChecklistTxnID]      INT              IDENTITY (1, 1) NOT NULL,
    [ContractorTerminationRequestID] INT              NULL,
    [IsExitInterview]                INT              NULL,
    [IsLaptopCollected]              INT              NULL,
    [IsCellphoneCollected]           INT              NULL,
    [IsOtherItemsCollected]          INT              NULL,
    [IsBatchIDCollected]             INT              NULL,
    [IsSobCollected]                 INT              NULL,
    [IsBelongingCollected]           INT              NULL,
    [IsKTDone]                       INT              NULL,
    [IsSystemAdminUpdated]           INT              NULL,
    [IsMailboxAcessRevoked]          INT              NULL,
    [IsRemoveFromWorkplace]          INT              NULL,
    [IsRemoveFromWhatsapp]           INT              NULL,
    [IsPasswordChanged]              INT              NULL,
    [CreatedDate]                    DATE             NULL,
    [CreatedBy]                      INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [ModifiedBy]                     INT              NULL,
    [CompanyID]                      TINYINT          NOT NULL,
    [IsChecklistApproved]            BIT              NULL,
    [TerminationOfBenefits]          INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OffBoardingChecklist] PRIMARY KEY CLUSTERED ([OffBoardingChecklistTxnID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OffBoardingChecklistTxn_ContractTerminationRequest] FOREIGN KEY ([ContractorTerminationRequestID]) REFERENCES [dbo].[ContractorTerminationRequest] ([ContractorTerminationRequestID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsExitInterview';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Not Approved , 1=Approved', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsChecklistApproved';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsBelongingCollected';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsPasswordChanged';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsSobCollected';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsRemoveFromWhatsapp';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsBatchIDCollected';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsRemoveFromWorkplace';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsOtherItemsCollected';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsMailboxAcessRevoked';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsCellphoneCollected';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsSystemAdminUpdated';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsLaptopCollected';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Yes,1=No,3=N/A', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'OffBoardingChecklistTxn', @level2type = N'COLUMN', @level2name = N'IsKTDone';


GO

