CREATE TABLE [dbo].[ContinentMaster] (
    [ContinentID]   INT              IDENTITY (1, 1) NOT NULL,
    [ContinentName] NVARCHAR (500)   NULL,
    [IsActive]      BIT              NULL,
    [CreatedBy]     INT              NULL,
    [CreatedDate]   DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

