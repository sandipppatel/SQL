CREATE TABLE [dbo].[HighestDegreeMaster] (
    [HighestDegreeID] INT              IDENTITY (1, 1) NOT NULL,
    [HighestDegree]   VARCHAR (100)    NULL,
    [CompanyID]       TINYINT          NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    [IsSearchable]    BIT              DEFAULT ((0)) NOT NULL,
    [SortOrder]       INT              NULL,
    CONSTRAINT [PK_HighestDegreeMaster] PRIMARY KEY CLUSTERED ([HighestDegreeID] ASC) WITH (FILLFACTOR = 90)
);


GO

