CREATE TABLE [dbo].[ClientDoableAndDonts] (
    [ClientDoableAndDontsID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]               INT              NOT NULL,
    [Note]                   VARCHAR (MAX)    NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [CurrentDate]            DATETIME         NULL,
    [IsDoable]               BIT              CONSTRAINT [DF_ClientDoableAndDonts_IsDoable] DEFAULT ((1)) NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_ClientDoableAndDonts_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientDoableAndDonts] PRIMARY KEY CLUSTERED ([ClientDoableAndDontsID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientMaster_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

