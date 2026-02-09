CREATE TABLE [dbo].[EmploymentRemoteDetails] (
    [EmployeeRemoteDetailsID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]       INT              NOT NULL,
    [IsRemote]                INT              NOT NULL,
    [RemoteStartDate]         DATETIME         NOT NULL,
    [RemoteEndDate]           DATETIME         NULL,
    [IsEssential]             BIT              NOT NULL,
    [IsRequiredOffSite]       INT              NOT NULL,
    [IsSymptomsVisible]       INT              NOT NULL,
    [CreatedOrModifiedDate]   DATETIME         NULL,
    [CreatedBy]               INT              NULL,
    [CompanyID]               TINYINT          NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentRemoteDetails] PRIMARY KEY CLUSTERED ([EmployeeRemoteDetailsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentRemoteDetails_EmploymentOATxn] FOREIGN KEY ([EmployeeRemoteDetailsID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

