CREATE TABLE [dbo].[CandidateEffectiveBillRate] (
    [CandidateEffectiveBillRateID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentMasterID]           INT              NOT NULL,
    [QBTPayRollTypeID]             INT              NOT NULL,
    [EffectiveBillRate]            NUMERIC (9, 2)   NOT NULL,
    [EffectiveDate]                DATETIME         NOT NULL,
    [Notes]                        VARCHAR (2000)   NULL,
    [CreatedBy]                    INT              NOT NULL,
    [CreatedDate]                  DATETIME         CONSTRAINT [DF_CandidateEffectiveBillRate_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                   INT              NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [EmploymentOATXNID]            INT              NOT NULL,
    [ClientID]                     INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_CandidateEffectiveBillRate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EffectivePayRate]             NUMERIC (9, 2)   NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEffectiveBillRate] PRIMARY KEY CLUSTERED ([CandidateEffectiveBillRateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateEffectiveBillRate_EmploymentMaster] FOREIGN KEY ([EmploymentMasterID]) REFERENCES [dbo].[EmploymentMaster] ([EmploymentMasterID]),
    CONSTRAINT [FK_CandidateEffectiveBillRate_QBTPayRollTypeMaster] FOREIGN KEY ([QBTPayRollTypeID]) REFERENCES [dbo].[QBTPayRollTypeMaster] ([QBTPayRollTypeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_Billrate]
    ON [dbo].[CandidateEffectiveBillRate]([EmploymentMasterID] ASC, [QBTPayRollTypeID] ASC, [EmploymentOATXNID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

