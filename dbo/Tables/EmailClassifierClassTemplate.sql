CREATE TABLE [dbo].[EmailClassifierClassTemplate] (
    [EmailClassifierClassTemplateID] INT              IDENTITY (1, 1) NOT NULL,
    [TemplateSubject]                VARCHAR (500)    NOT NULL,
    [TemplateBody]                   VARCHAR (MAX)    NULL,
    [TemplateTypeID]                 INT              NULL,
    [EmailClassifierClassTypeID]     INT              NOT NULL,
    [IsActive]                       BIT              CONSTRAINT [DF_EmailClassifierClassTemplate_IsActive] DEFAULT ((1)) NOT NULL,
    [CreateBy]                       INT              NULL,
    [CreatedDate]                    DATETIME         CONSTRAINT [DF_EmailClassifierClassTemplate_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                     INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL
);


GO

