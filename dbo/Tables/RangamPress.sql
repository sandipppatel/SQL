CREATE TABLE [dbo].[RangamPress] (
    [PressID]          FLOAT (53)       NULL,
    [PressTitle]       NVARCHAR (255)   NULL,
    [PressLinkURL]     NVARCHAR (255)   NULL,
    [PressDescription] NVARCHAR (MAX)   NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL
);


GO

