CREATE TABLE [dbo].[IncentiveConfigMaster] (
    [IncentiveConfigID] INT              IDENTITY (1, 1) NOT NULL,
    [RoleID]            INT              NOT NULL,
    [Years]             INT              NOT NULL,
    [Quarters]          INT              NOT NULL,
    [QuarterStartDate]  DATETIME         NOT NULL,
    [QuarterEndDate]    DATETIME         NOT NULL,
    [MarginMin]         NUMERIC (9, 2)   NOT NULL,
    [MarginMax]         NUMERIC (9, 2)   NULL,
    [ProposedAmount]    NUMERIC (9, 2)   NOT NULL,
    [IncentiveTypeID]   INT              NOT NULL,
    [ConditionID]       INT              NOT NULL,
    [CompanyID]         TINYINT          NOT NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [ModifiedBy]        INT              NOT NULL,
    [ModifiedDate]      DATETIME         NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IncentiveConfigMaster] PRIMARY KEY CLUSTERED ([IncentiveConfigID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_IncentiveConfigMaster_ConditionMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster] ([RoleID])
);


GO

