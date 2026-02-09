CREATE TABLE [dbo].[ClientLogoTxn] (
    [ClientLogoTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]        INT              NOT NULL,
    [LogoImage]       VARBINARY (MAX)  NOT NULL,
    [LogoName]        VARCHAR (100)    NOT NULL,
    [LogoType]        VARCHAR (100)    NOT NULL,
    [IsActive]        BIT              CONSTRAINT [DF_ClientLogoTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]     DATETIME         CONSTRAINT [DF_ClientLogoTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]       INT              NOT NULL,
    [ModifiedDate]    DATETIME         NULL,
    [ModifiedBy]      INT              NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientLogoTxn] PRIMARY KEY CLUSTERED ([ClientLogoTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientLogoTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

