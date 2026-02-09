CREATE TABLE [dbo].[ContractorTerminationRequest] (
    [ContractorTerminationRequestID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]              INT              NOT NULL,
    [WorkOrder]                      VARCHAR (50)     NULL,
    [OriginalAssignmentEndDate]      DATETIME         NULL,
    [ActualAssignmentEndDate]        DATETIME         NULL,
    [ReasonforTermination]           VARCHAR (500)    NULL,
    [IsCandidateNotified]            BIT              NOT NULL,
    [NotifyDate]                     DATETIME         NULL,
    [IsItemsReturned]                BIT              NOT NULL,
    [Notes]                          VARCHAR (8000)   NULL,
    [CreatedBy]                      INT              NOT NULL,
    [CreatedDate]                    DATETIME         NOT NULL,
    [ModifiedBy]                     INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_ContractorTerminationRequest_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ReasonforTerminationID]         INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContractorTerminationRequest] PRIMARY KEY CLUSTERED ([ContractorTerminationRequestID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ContractorTerminationRequest_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[ContractorTerminationRequest]
    ([WorkOrder] LANGUAGE 1033, [ReasonforTermination] LANGUAGE 1033, [Notes] LANGUAGE 1033)
    KEY INDEX [PK_ContractorTerminationRequest]
    ON [ContractorTerminationRequestCatalog];


GO

