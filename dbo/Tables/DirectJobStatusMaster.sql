CREATE TABLE [dbo].[DirectJobStatusMaster] (
    [DirectJobStatusMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [StatusName]              VARCHAR (100)    NOT NULL,
    [CompanyID]               INT              NOT NULL,
    [IsActive]                BIT              CONSTRAINT [DF_DirectJobStatusMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]             DATETIME         CONSTRAINT [DF_DirectJobStatusMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [ModifiedDate]            DATETIME         NULL,
    [ModifedBy]               INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    [SortNumber]              INT              DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_DirectJobStatusMaster] PRIMARY KEY CLUSTERED ([DirectJobStatusMasterID] ASC) WITH (FILLFACTOR = 95)
);


GO

