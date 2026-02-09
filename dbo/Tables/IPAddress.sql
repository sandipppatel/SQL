CREATE TABLE [dbo].[IPAddress] (
    [ID]           NUMERIC (10)     NOT NULL,
    [IPRangeStart] NVARCHAR (255)   NULL,
    [IPRangeEnd]   NVARCHAR (255)   NULL,
    [Country]      NVARCHAR (255)   NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_IPAddress_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IPAddress] PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

