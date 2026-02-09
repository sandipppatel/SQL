CREATE TABLE [dbo].[MediaMaster] (
    [MediaMasterID]                  INT              IDENTITY (1, 1) NOT NULL,
    [MediaTypeMasterID]              TINYINT          NOT NULL,
    [MediaStatusID]                  TINYINT          NOT NULL,
    [Title]                          VARCHAR (500)    NOT NULL,
    [Description]                    VARCHAR (MAX)    NOT NULL,
    [MediaURL]                       VARCHAR (250)    NULL,
    [SortID]                         INT              NULL,
    [PostedDate]                     DATETIME         NULL,
    [CreatedBy]                      INT              NOT NULL,
    [CreatedDate]                    DATETIME         CONSTRAINT [DF_MediaMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                     INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [IsPressDisplayOnHome]           BIT              DEFAULT ((0)) NOT NULL,
    [IsTestimonialDisplayOnHomePage] BIT              DEFAULT ((0)) NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaMaster] PRIMARY KEY CLUSTERED ([MediaMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [IX_MediaMaster_MediaTypeMasterID_MediaStatusID]
    ON [dbo].[MediaMaster]([MediaTypeMasterID] ASC, [MediaStatusID] ASC) WITH (FILLFACTOR = 90);


GO

