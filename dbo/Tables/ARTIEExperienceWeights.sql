CREATE TABLE [dbo].[ARTIEExperienceWeights] (
    [ARTIEExperienceWeightID] INT              IDENTITY (1, 1) NOT NULL,
    [ARTIEExperienceName]     VARCHAR (255)    NULL,
    [ARTIEExperienceWeight]   DECIMAL (10, 2)  NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ARTIEExperienceWeightID] ASC) WITH (FILLFACTOR = 90)
);


GO

