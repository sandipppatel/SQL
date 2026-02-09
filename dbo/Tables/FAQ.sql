CREATE TABLE [dbo].[FAQ] (
    [FAQId]          INT              IDENTITY (1, 1) NOT NULL,
    [Question]       VARCHAR (200)    NOT NULL,
    [Answer]         VARCHAR (MAX)    NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_FAQ_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    [UserCategoryId] INT              NULL,
    [IsActive]       BIT              NULL,
    CONSTRAINT [PK_FAQ] PRIMARY KEY CLUSTERED ([FAQId] ASC) WITH (FILLFACTOR = 90)
);


GO

