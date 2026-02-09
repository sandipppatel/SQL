CREATE TABLE [dbo].[UKPostCodeArea] (
    [PostCodeArea]     VARCHAR (150)    NULL,
    [pcd]              VARCHAR (150)    NULL,
    [UKPostCodeAreaID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([UKPostCodeAreaID] ASC) WITH (FILLFACTOR = 90)
);


GO

