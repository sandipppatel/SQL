CREATE TABLE [dbo].[SupportProviderContactTxn] (
    [SupportProviderContactTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [AddressID]                   INT              NULL,
    [SupportProviderID]           INT              NOT NULL,
    [ContactPersonName]           VARCHAR (50)     NOT NULL,
    [OfficeNumber]                VARCHAR (15)     NULL,
    [Fax]                         VARCHAR (15)     NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [PositionGroupMasterID]       INT              NULL,
    [Title]                       VARCHAR (250)    NULL,
    [Email]                       VARCHAR (250)    NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [SupportProviderContactTxn_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [IsActive]                    BIT              CONSTRAINT [SupportProviderContactTxn_IsActive] DEFAULT ((1)) NULL,
    [UserID]                      INT              NULL,
    [IsPrimary]                   INT              NULL,
    CONSTRAINT [PK_SupportProviderContactTxn] PRIMARY KEY CLUSTERED ([SupportProviderContactTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderContactTxn_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]) NOT FOR REPLICATION,
    CONSTRAINT [FK_SupportProviderContactTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

