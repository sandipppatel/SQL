CREATE TABLE [dbo].[EmploymentRemoteDetailsComments] (
    [EmploymentRemoteDetailsCommentsID] INT              IDENTITY (1, 1) NOT NULL,
    [Comments]                          VARCHAR (MAX)    NOT NULL,
    [CreatedBy]                         INT              NOT NULL,
    [CreatedDate]                       DATETIME         NOT NULL,
    [CompanyID]                         TINYINT          NOT NULL,
    [EmploymentOATxnID]                 INT              NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentRemoteDetailsComments] PRIMARY KEY CLUSTERED ([EmploymentRemoteDetailsCommentsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentRemoteDetailsComments_EmploymentOATxn] FOREIGN KEY ([EmploymentOATxnID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

