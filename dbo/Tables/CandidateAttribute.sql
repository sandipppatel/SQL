CREATE TABLE [dbo].[CandidateAttribute] (
    [CandidateAttributeID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]          INT            NULL,
    [AttributeName]        NVARCHAR (200) NOT NULL,
    [AttributeValue]       NVARCHAR (MAX) NOT NULL,
    [IpAddress]            VARCHAR (15)   NULL,
    [BrowserInfo]          NVARCHAR (MAX) NULL,
    [CreatedDate]          DATETIME       NOT NULL,
    [CreatedBy]            INT            NULL,
    [UpdatedDate]          DATETIME       NULL,
    [UpdatedBy]            INT            NULL,
    CONSTRAINT [PK_CandidateAttribute] PRIMARY KEY CLUSTERED ([CandidateAttributeID] ASC) WITH (FILLFACTOR = 90)
);


GO

