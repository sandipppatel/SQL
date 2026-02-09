CREATE TABLE [dbo].[VeteranDisclosureMaster] (
    [VeteranDisclosureID]   INT              IDENTITY (1, 1) NOT NULL,
    [VeteranDisclosureText] VARCHAR (50)     NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [CompanyID]             INT              NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranDisclosureMaster] PRIMARY KEY CLUSTERED ([VeteranDisclosureID] ASC) WITH (FILLFACTOR = 90)
);


GO

