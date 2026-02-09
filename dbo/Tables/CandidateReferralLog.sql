CREATE TABLE [dbo].[CandidateReferralLog] (
    [CandidateReferredLogByID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateReferredByID]    INT              NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [ReferredName]             VARCHAR (250)    NULL,
    [ReferredEmail]            VARCHAR (250)    NULL,
    [ReferredPhone]            VARCHAR (15)     NULL,
    [ReferredRelationship]     VARCHAR (50)     NULL,
    [ClientID]                 INT              NULL,
    [IsRCIEmployee]            BIT              NULL,
    [Companyid]                INT              NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [SourceComment]            VARCHAR (100)    NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO

