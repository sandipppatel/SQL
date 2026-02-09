CREATE TABLE [dbo].[EmploymentHealthInsuranceComment] (
    [EHealthInsuranceCommentID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentHealthInsuranceID] INT              NOT NULL,
    [Comments]                    VARCHAR (MAX)    NOT NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_EmploymentHealthInsuranceComment_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_EmploymentHealthInsuranceComment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentHealthInsuranceComment] PRIMARY KEY CLUSTERED ([EHealthInsuranceCommentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentHealthInsuranceComment_EmploymentHealthInsurance] FOREIGN KEY ([EmploymentHealthInsuranceID]) REFERENCES [dbo].[EmploymentHealthInsurance] ([EmploymentHealthInsuranceID])
);


GO

