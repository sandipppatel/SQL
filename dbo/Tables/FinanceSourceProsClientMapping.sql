CREATE TABLE [dbo].[FinanceSourceProsClientMapping] (
    [FinanceSourceProsClientMappingID] INT              IDENTITY (1, 1) NOT NULL,
    [FinanceClientID]                  INT              NOT NULL,
    [ClientID]                         INT              NOT NULL,
    [CompanyID]                        TINYINT          CONSTRAINT [DF_FinanceSourceProsClientMapping_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FinanceSourceProsClientMapping] PRIMARY KEY CLUSTERED ([FinanceSourceProsClientMappingID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_FinanceSourceProsClientMapping_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_FinanceSourceProsClientMapping_FinanceClientMaster] FOREIGN KEY ([FinanceClientID]) REFERENCES [dbo].[FinanceClientMaster] ([FinanceClientID])
);


GO

