CREATE TABLE [dbo].[ClientContactTxn] (
    [ClientContactTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]           INT              NOT NULL,
    [ClientContactName]  VARCHAR (100)    NOT NULL,
    [Email]              VARCHAR (255)    NULL,
    [ContactNumber]      VARCHAR (20)     NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [AddressID]          INT              NULL,
    [Title]              VARCHAR (100)    NULL,
    [IsActive]           BIT              CONSTRAINT [DF_ClientContactTxn_IsActive] DEFAULT ((0)) NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_ClientContactTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsEmailSubscribe]   BIT              CONSTRAINT [DF_ClientContactTxn_IsEmailSubscribe] DEFAULT ((1)) NULL,
    [IsPrimary]          BIT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    [CountryID]          INT              NULL,
    [LinkedInURL]        VARCHAR (500)    NULL,
    CONSTRAINT [PK_ClientContactTxn] PRIMARY KEY CLUSTERED ([ClientContactTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientContactTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ClientContactTxn_CompanyID]
    ON [dbo].[ClientContactTxn]([CompanyID] ASC)
    INCLUDE([ClientID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ClientContactTxn_ClientID]
    ON [dbo].[ClientContactTxn]([ClientID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

