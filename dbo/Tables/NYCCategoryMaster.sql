CREATE TABLE [dbo].[NYCCategoryMaster] (
    [NYCCategoryID]      INT              NOT NULL,
    [CategoryName]       VARCHAR (100)    NULL,
    [CategoryIcon]       VARCHAR (100)    NULL,
    [CreatedUser]        INT              NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_NYCCategoryMaster_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedUser]       INT              NULL,
    [ModifiedDate]       DATETIME         CONSTRAINT [DF_NYCCategoryMaster_ModifiedDate] DEFAULT (getdate()) NULL,
    [ClientId]           INT              NULL,
    [ProposedHourlyRate] NUMERIC (10, 2)  DEFAULT ((0)) NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_NYCCategoryMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NYCCategoryMaster] PRIMARY KEY CLUSTERED ([NYCCategoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

