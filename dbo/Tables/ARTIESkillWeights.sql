CREATE TABLE [dbo].[ARTIESkillWeights] (
    [ARTIESkillWeightID]   INT              IDENTITY (1, 1) NOT NULL,
    [ARTIESkillWeightName] VARCHAR (255)    NULL,
    [ARTIESkillWeight]     DECIMAL (10, 2)  NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ARTIESkillWeightID] ASC) WITH (FILLFACTOR = 90)
);


GO

