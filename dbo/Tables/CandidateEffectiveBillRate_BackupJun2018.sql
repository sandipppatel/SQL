CREATE TABLE [dbo].[CandidateEffectiveBillRate_BackupJun2018] (
    [CandidateEffectiveBillRateID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentMasterID]           INT              NOT NULL,
    [QBTPayRollTypeID]             INT              NOT NULL,
    [EffectiveBillRate]            NUMERIC (9, 2)   NOT NULL,
    [EffectiveDate]                DATETIME         NOT NULL,
    [Notes]                        VARCHAR (2000)   NULL,
    [CreatedBy]                    INT              NOT NULL,
    [CreatedDate]                  DATETIME         NOT NULL,
    [ModifiedBy]                   INT              NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [EmploymentOATXNID]            INT              NOT NULL,
    [ClientID]                     INT              NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL
);


GO

