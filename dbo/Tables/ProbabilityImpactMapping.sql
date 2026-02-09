CREATE TABLE [dbo].[ProbabilityImpactMapping] (
    [ProbabilityImpactMappingID] INT              IDENTITY (1, 1) NOT NULL,
    [ProbabilityID]              INT              NULL,
    [ImpactID]                   INT              NULL,
    [RiskValue]                  INT              NULL,
    [CompanyID]                  TINYINT          NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProbabilityImpactMapping] PRIMARY KEY CLUSTERED ([ProbabilityImpactMappingID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ProbabilityImpactMapping_ImpactMaster] FOREIGN KEY ([ImpactID]) REFERENCES [dbo].[ImpactMaster] ([ImpactID]),
    CONSTRAINT [FK_ProbabilityImpactMapping_ProbablityMaster] FOREIGN KEY ([ProbabilityID]) REFERENCES [dbo].[ProbabilityMaster] ([ProbabilityID])
);


GO

