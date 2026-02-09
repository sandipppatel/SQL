CREATE TABLE [dbo].[EmploymentEnd] (
    [EmploymentEndID]           INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]         INT              NOT NULL,
    [EmploymentExpectedEndDate] DATETIME         NULL,
    [ModifiedDate]              DATETIME         NULL,
    [UserID]                    INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_EmploymentEnd_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentEnd] PRIMARY KEY CLUSTERED ([EmploymentEndID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentEnd_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [FK_EmploymentEnd_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_EmploymentEnd_EmploymentOATXNID]
    ON [dbo].[EmploymentEnd]([EmploymentOATXNID] ASC)
    INCLUDE([EmploymentExpectedEndDate], [ModifiedDate]) WITH (FILLFACTOR = 85);


GO

