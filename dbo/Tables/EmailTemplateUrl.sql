CREATE TABLE [dbo].[EmailTemplateUrl] (
    [Templateurlid]             INT              IDENTITY (1, 1) NOT NULL,
    [hashtag]                   VARCHAR (50)     NULL,
    [hashtagdescription]        VARCHAR (100)    NULL,
    [hashtagurl]                VARCHAR (100)    NULL,
    [TenantTemplateLayoutTxnId] INT              DEFAULT ((1)) NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([Templateurlid] ASC) WITH (FILLFACTOR = 85)
);


GO

