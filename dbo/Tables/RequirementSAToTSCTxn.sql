CREATE TABLE [dbo].[RequirementSAToTSCTxn] (
    [ID]               INT              IDENTITY (1, 1) NOT NULL,
    [SARequirementID]  INT              NOT NULL,
    [TSCRequirementID] INT              NOT NULL,
    [CompanyID]        INT              NULL,
    [CreatedBy]        INT              NOT NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [CrossPostStatus]  BIT              NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSAToTSCTxn] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90)
);


GO

