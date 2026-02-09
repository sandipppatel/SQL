CREATE TABLE [dbo].[PerformanceParameter] (
    [PerformanceID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SubmissionPerday]  INT              NOT NULL,
    [InterviewPerMonth] INT              NOT NULL,
    [HiresPerMonth]     INT              NOT NULL,
    [CallsPerDay]       INT              NOT NULL,
    [ResourceWorked]    INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_PerformanceParameter_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PerformanceParameter] PRIMARY KEY CLUSTERED ([PerformanceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

