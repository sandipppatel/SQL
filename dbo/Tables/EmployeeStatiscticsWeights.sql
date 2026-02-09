CREATE TABLE [dbo].[EmployeeStatiscticsWeights] (
    [EmployeeStatiscticsWeightsID] INT              IDENTITY (1, 1) NOT NULL,
    [ReqWorkedOn]                  INT              NULL,
    [TimeTakenToWork]              INT              NULL,
    [PreciseSearch]                INT              NULL,
    [EmailOpenRead]                INT              NULL,
    [ProspectiveSubmission]        INT              NULL,
    [SubmissionOfferAccepted]      INT              NULL,
    [HiredCandidate]               INT              NULL,
    [Rejected]                     INT              NULL,
    [CreatedBy]                    VARCHAR (150)    NULL,
    [CreatedDatetime]              DATETIME         CONSTRAINT [DF_EmployeeStatiscticsWeights_CreatedDatetime] DEFAULT (getdate()) NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmployeeStatiscticsWeights] PRIMARY KEY CLUSTERED ([EmployeeStatiscticsWeightsID] ASC) WITH (FILLFACTOR = 90)
);


GO

