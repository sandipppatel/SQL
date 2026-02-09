CREATE TABLE [dbo].[TempRequirementPerformanceSummary] (
    [TeamLead]                     VARCHAR (25)     NULL,
    [PRSubmission]                 INT              NULL,
    [PRRequirements]               INT              NULL,
    [PRPositions]                  INT              NULL,
    [PRSlots]                      INT              NULL,
    [OPSubmission]                 INT              NULL,
    [OPRequirements]               INT              NULL,
    [TotalResources]               INT              NULL,
    [PresentResources]             INT              NULL,
    [DailySubAverageRequired]      INT              NULL,
    [DailySubmissionActualAverage] DECIMAL (5, 2)   NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_TempRequirementPerformanceSummary_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL
);


GO

