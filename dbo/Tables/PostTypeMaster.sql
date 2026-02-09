CREATE TABLE [dbo].[PostTypeMaster] (
    [PostTypeMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [PostType]         VARCHAR (50)     NOT NULL,
    [IsActive]         BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([PostTypeMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

