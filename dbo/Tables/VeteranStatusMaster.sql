CREATE TABLE [dbo].[VeteranStatusMaster] (
    [VeteranStatusID]   INT              IDENTITY (1, 1) NOT NULL,
    [VeteranStatusText] VARCHAR (50)     NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [CompanyID]         INT              NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranStatusMaster] PRIMARY KEY CLUSTERED ([VeteranStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

