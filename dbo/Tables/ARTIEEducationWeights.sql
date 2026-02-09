CREATE TABLE [dbo].[ARTIEEducationWeights] (
    [ARTIEEducationWeightID]   INT              IDENTITY (1, 1) NOT NULL,
    [ARTIEEducationWeightName] VARCHAR (255)    NULL,
    [ARTIEEducationWeight]     DECIMAL (10, 2)  NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ARTIEEducationWeightID] ASC) WITH (FILLFACTOR = 90)
);


GO

