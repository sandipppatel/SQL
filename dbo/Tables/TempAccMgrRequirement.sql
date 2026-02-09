CREATE TABLE [dbo].[TempAccMgrRequirement] (
    [RequirementUserTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]        INT              NULL,
    [RequirementManager]   INT              NULL,
    [TeamLead]             INT              NULL,
    [ResourceCoordinator]  INT              NULL,
    [AccountManager]       INT              NULL,
    [IsTLApproved]         BIT              NOT NULL,
    [IsRCApproved]         BIT              NOT NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_TempAccMgrRequirement_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL
);


GO

