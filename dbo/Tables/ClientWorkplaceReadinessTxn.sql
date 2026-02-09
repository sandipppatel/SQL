CREATE TABLE [dbo].[ClientWorkplaceReadinessTxn] (
    [ClientWorkplaceReadinessTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                      INT              NOT NULL,
    [WorkplaceReadinessMasterId]    INT              NOT NULL,
    [IsActive]                      BIT              CONSTRAINT [DF_ClientWorkplaceReadinessTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF_ClientWorkplaceReadinessTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                     INT              NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientWorkplaceReadinessTxn] PRIMARY KEY CLUSTERED ([ClientWorkplaceReadinessTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientWorkplaceReadinessTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

