CREATE TABLE [dbo].[PopupAnnouncement] (
    [PopupAnnouncementID] INT           IDENTITY (1, 1) NOT NULL,
    [Title]               VARCHAR (255) NULL,
    [IsDissmissable]      BIT           CONSTRAINT [DF__PopupAnno__IsDis__61013414] DEFAULT ((1)) NULL,
    [Message]             VARCHAR (MAX) NOT NULL,
    [DisplayForAllUser]   BIT           CONSTRAINT [DF__PopupAnno__Displ__61F5584D] DEFAULT ((1)) NULL,
    [IsActive]            BIT           NOT NULL,
    [PlateformID]         INT           NULL,
    CONSTRAINT [PK__PopupAnn__7DC12F6B3EB17110] PRIMARY KEY CLUSTERED ([PopupAnnouncementID] ASC) WITH (FILLFACTOR = 90)
);


GO

