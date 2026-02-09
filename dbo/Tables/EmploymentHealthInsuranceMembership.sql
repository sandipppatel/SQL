CREATE TABLE [dbo].[EmploymentHealthInsuranceMembership] (
    [EHealthInsuranceMembershipID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentHealthInsuranceID]  INT              NOT NULL,
    [MembershipID]                 VARCHAR (50)     NOT NULL,
    [CreatedBy]                    INT              NULL,
    [CreatedDate]                  DATETIME         CONSTRAINT [DF_EmploymentHealthInsuranceMembership_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                   INT              NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_EmploymentHealthInsuranceMembership_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentHealthInsuranceMembership] PRIMARY KEY CLUSTERED ([EHealthInsuranceMembershipID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentHealthInsuranceMembership_EmploymentHealthInsurance] FOREIGN KEY ([EmploymentHealthInsuranceID]) REFERENCES [dbo].[EmploymentHealthInsurance] ([EmploymentHealthInsuranceID])
);


GO

