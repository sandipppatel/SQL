CREATE TABLE [dbo].[OfferReceivedMaster] (
    [OfferReceivedID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IsOfferReceived]      BIT              NOT NULL,
    [OfferReceivedComment] NVARCHAR (MAX)   NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_OfferReceivedMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferReceivedMaster] PRIMARY KEY CLUSTERED ([OfferReceivedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

