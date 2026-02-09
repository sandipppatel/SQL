CREATE TABLE [dbo].[ARTIEWeights] (
    [ARTIEWeightsID]  INT              IDENTITY (1, 1) NOT NULL,
    [ARTIEWeightName] VARCHAR (255)    NULL,
    [ARTIEWeight]     DECIMAL (10, 2)  NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ARTIEWeightsID] ASC) WITH (FILLFACTOR = 90)
);


GO

