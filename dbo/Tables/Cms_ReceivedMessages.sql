CREATE TABLE [dbo].[Cms_ReceivedMessages] (
    [ReceivedMessagesId] INT             IDENTITY (1, 1) NOT NULL,
    [MessageSid]         NVARCHAR (50)   NOT NULL,
    [FromNumber]         NVARCHAR (20)   NOT NULL,
    [ToNumber]           NVARCHAR (20)   NOT NULL,
    [Body]               NVARCHAR (MAX)  NULL,
    [FromCountry]        NVARCHAR (10)   NULL,
    [ToCountry]          NVARCHAR (10)   NULL,
    [ApiVersion]         NVARCHAR (10)   NULL,
    [NumMedia]           INT             DEFAULT ((0)) NOT NULL,
    [MediaUrl]           NVARCHAR (2083) NULL,
    [MediaContentType]   NVARCHAR (100)  NULL,
    [CreatedAt]          DATETIME        DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([ReceivedMessagesId] ASC)
);


GO

