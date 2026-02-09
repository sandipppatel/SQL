CREATE TYPE [dbo].[VeteranUserPastCivilianEmploymentDetailType] AS TABLE (
    [VeteranUserPastCivilianEmploymentDetailID] INT            NOT NULL,
    [CompanyName]                               VARCHAR (150)  NULL,
    [CompanyLocation]                           VARCHAR (100)  NULL,
    [PositionName]                              VARCHAR (150)  NULL,
    [EmploymentStartDate]                       VARCHAR (20)   NULL,
    [EmploymentEndDate]                         VARCHAR (20)   NULL,
    [AccomplishmentPosition]                    VARCHAR (4000) NULL,
    [MonthlyIncome]                             DECIMAL (8, 2) NULL);


GO

