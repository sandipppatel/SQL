CREATE TABLE [dbo].[VeteranUserPastCivilianEmploymentDetail] (
    [VeteranUserPastCivilianEmploymentDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserPastCivilianEmploymentID]       INT              NOT NULL,
    [CompanyName]                               VARCHAR (150)    NULL,
    [CompanyLocation]                           VARCHAR (100)    NULL,
    [PositionName]                              VARCHAR (150)    NULL,
    [EmploymentStartDate]                       VARCHAR (20)     NULL,
    [EmploymentEndDate]                         VARCHAR (20)     NULL,
    [AccomplishmentPosition]                    VARCHAR (4000)   NULL,
    [MonthlyIncome]                             DECIMAL (8, 2)   NULL,
    [LinkID]                                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserPastCivilianEmploymentDetail] PRIMARY KEY CLUSTERED ([VeteranUserPastCivilianEmploymentDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserPastCivilianEmploymentDetail_VeteranUserPastCivilianEmployment] FOREIGN KEY ([VeteranUserPastCivilianEmploymentID]) REFERENCES [dbo].[VeteranUserPastCivilianEmployment] ([VeteranUserPastCivilianEmploymentID])
);


GO

