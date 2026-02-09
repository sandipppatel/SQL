CREATE TABLE [dbo].[EmploymentTraining] (
    [EmploymentTrainingID]        INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]           INT              NOT NULL,
    [StartDate]                   DATETIME         NOT NULL,
    [EndDate]                     DATETIME         NULL,
    [EmploymentTrainingPurposeID] INT              NOT NULL,
    [CourseName]                  VARCHAR (250)    NULL,
    [IsAffectPerformance]         BIT              CONSTRAINT [DF_EmploymentTraining_IsAffectPerformance] DEFAULT ((0)) NOT NULL,
    [Reason]                      VARCHAR (500)    NULL,
    [CreatedBy]                   INT              NOT NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_EmploymentTraining_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_EmploymentTraining_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentTraining] PRIMARY KEY CLUSTERED ([EmploymentTrainingID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentTraining_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [fk_EmploymentTraining_EmploymentTrainingPurposeMaster] FOREIGN KEY ([EmploymentTrainingPurposeID]) REFERENCES [dbo].[EmploymentTrainingPurposeMaster] ([EmploymentTrainingPurposeID])
);


GO

