CREATE TABLE [dbo].[ClientInterviewTemplate] (
    [ClientInterviewTemplateID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]                  INT              NOT NULL,
    [InterviewTemplateText]     VARCHAR (MAX)    NULL,
    [IsActive]                  BIT              NOT NULL,
    [CreatedDate]               DATETIME         NULL,
    [CreatedBy]                 INT              NULL,
    [ModifiedDate]              DATETIME         NULL,
    [ModifiedBy]                INT              NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_ClientInterviewTemplatel_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InterviewTitleText]        VARCHAR (250)    NOT NULL,
    [IsDefault]                 BIT              NOT NULL,
    [TemplateType]              INT              DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientInterviewTemplate] PRIMARY KEY CLUSTERED ([ClientInterviewTemplateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientInterviewTemplate_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

