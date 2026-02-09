CREATE TABLE [dbo].[RedeploymentConsultantNote] (
    [ID]                  INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]     INT              NULL,
    [FileDocument]        VARBINARY (MAX)  NULL,
    [FileType]            VARCHAR (255)    NULL,
    [FileExtension]       VARCHAR (10)     NULL,
    [FileName]            VARCHAR (300)    NULL,
    [Notes]               NVARCHAR (2000)  NULL,
    [CandidateID]         INT              NULL,
    [CreatedOrModifiedBy] INT              NULL,
    [CreatedDate]         DATETIME         NULL,
    [CompanyID]           INT              NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RedeploymentConsultantNote] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

