CREATE TABLE [dbo].[EventDetailTxn] (
    [EventDetailTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [MediaMasterID]    INT              NOT NULL,
    [StartDate]        DATETIME         NOT NULL,
    [EndDate]          DATETIME         NOT NULL,
    [BoothNo]          VARCHAR (250)    NULL,
    [Address]          VARCHAR (2000)   NOT NULL,
    [OurRoleInEvent]   VARCHAR (500)    NULL,
    [GalleryURL]       VARCHAR (500)    NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EventDetailTxn] PRIMARY KEY CLUSTERED ([EventDetailTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EventDetailTxn_MediaMaster] FOREIGN KEY ([MediaMasterID]) REFERENCES [dbo].[MediaMaster] ([MediaMasterID])
);


GO

