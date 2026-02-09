CREATE TABLE [dbo].[EmployeeDelayed] (
    [EmployeeDelayedID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID] INT              NOT NULL,
    [EmailTo]           VARCHAR (MAX)    NULL,
    [EmailBcc]          VARCHAR (MAX)    NULL,
    [EmailSubject]      VARCHAR (MAX)    NULL,
    [EmailBody]         NVARCHAR (MAX)   NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_EmployeeDelayed_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_EmployeeDelayed_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EmailCC]           VARCHAR (MAX)    NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmployeeDelayed] PRIMARY KEY CLUSTERED ([EmployeeDelayedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmployeeDelayed_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

