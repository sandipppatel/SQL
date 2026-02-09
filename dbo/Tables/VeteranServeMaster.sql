CREATE TABLE [dbo].[VeteranServeMaster] (
    [VeteranServeID]   INT              IDENTITY (1, 1) NOT NULL,
    [VeteranServeText] VARCHAR (50)     NOT NULL,
    [CompanyID]        INT              NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranServeMaster] PRIMARY KEY CLUSTERED ([VeteranServeID] ASC) WITH (FILLFACTOR = 90)
);


GO

