CREATE TABLE [dbo].[UKPOscodes] (
    [pcd]      VARCHAR (50)     NULL,
    [lat]      FLOAT (53)       NULL,
    [long]     FLOAT (53)       NULL,
    [cty]      VARCHAR (MAX)    NULL,
    [ctry]     VARCHAR (50)     NULL,
    [ward]     VARCHAR (MAX)    NULL,
    [rgn]      VARCHAR (MAX)    NULL,
    [postcode] VARCHAR (MAX)    NULL,
    [area]     VARCHAR (50)     NULL,
    [ID]       INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90)
);


GO

