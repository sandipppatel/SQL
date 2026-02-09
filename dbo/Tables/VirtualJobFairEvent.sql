CREATE TABLE [dbo].[VirtualJobFairEvent] (
    [VirtualJobFairEventId] INT              IDENTITY (1, 1) NOT NULL,
    [EventTitle]            VARCHAR (100)    NOT NULL,
    [EventStartDate]        DATETIME         NOT NULL,
    [EventEndDate]          DATETIME         NOT NULL,
    [Description]           VARCHAR (1000)   NULL,
    [ClientID]              INT              NOT NULL,
    [WebSiteUrl]            VARCHAR (100)    NULL,
    [IsActive]              BIT              DEFAULT ((0)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([VirtualJobFairEventId] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

