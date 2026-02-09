CREATE TABLE [dbo].[ConsultantWorkDtl] (
    [ConsultantWorkID]            INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NULL,
    [ClientName]                  VARCHAR (50)     NULL,
    [Candidatename]               VARCHAR (80)     NULL,
    [EmpStartdate]                DATETIME         NULL,
    [EmpEnddate]                  DATETIME         NULL,
    [Startdate]                   DATETIME         NULL,
    [Enddate]                     DATETIME         NULL,
    [BillRate]                    DECIMAL (10, 2)  NULL,
    [MonthWeek]                   VARCHAR (25)     NULL,
    [WeekNO]                      INT              NULL,
    [EmploymentProjectStatusText] VARCHAR (50)     NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_ConsultantWorkDtl_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL
);


GO

