CREATE TABLE [dbo].[MediaCategoryMaster] (
    [MediaCategoryID] INT              IDENTITY (1, 1) NOT NULL,
    [CategoryName]    VARCHAR (250)    NOT NULL,
    [CategoryURL]     VARCHAR (250)    NULL,
    [IsActive]        BIT              CONSTRAINT [DF_MediaCategoryMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]       INT              NOT NULL,
    [CreatedDate]     DATETIME         NOT NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaCategoryMaster] PRIMARY KEY CLUSTERED ([MediaCategoryID] ASC) WITH (FILLFACTOR = 90)
);


GO

