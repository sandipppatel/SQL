CREATE TABLE [dbo].[CandidatePastEmploymentAddressTxn] (
    [CPEAddressTxnID]           INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidatePastEmploymentID] INT              NOT NULL,
    [AddressID]                 INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_CandidatePastEmploymentAddressTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidatePastEmploymentAddressTxn] PRIMARY KEY CLUSTERED ([CPEAddressTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidatePastEmploymentAddressTxn_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_CandidatePastEmploymentAddressTxn_CandidatePastEmployment] FOREIGN KEY ([CandidatePastEmploymentID]) REFERENCES [dbo].[CandidatePastEmployment] ([CandidatePastEmploymentID])
);


GO

