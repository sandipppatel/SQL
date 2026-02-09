CREATE TABLE [dbo].[EmployeeFurlough] (
    [FurloughID]        INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID] INT              NOT NULL,
    [Location]          VARCHAR (150)    NULL,
    [StartDate]         DATETIME         NOT NULL,
    [EndDate]           DATETIME         NULL,
    [ReturnDate]        DATETIME         NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_EmployeeFurlough_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_EmployeeFurlough_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmployeeFurlough] PRIMARY KEY CLUSTERED ([FurloughID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmployeeFurlough_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

