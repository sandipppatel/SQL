CREATE TABLE [dbo].[IncentiveConfirmation] (
    [IncentiveConfirmationId] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID]     INT              NOT NULL,
    [Status]                  INT              NOT NULL,
    [Active]                  BIT              CONSTRAINT [DF_IncentiveConfirmation_Active] DEFAULT ((1)) NOT NULL,
    [CreationDate]            DATETIME         NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [ModificationDate]        DATETIME         NOT NULL,
    [ModifiedBy]              INT              NOT NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_IncentiveConfirmation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IncentiveConfirmation] PRIMARY KEY CLUSTERED ([IncentiveConfirmationId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_IncentiveConfirmation_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID])
);


GO

