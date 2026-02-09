CREATE TABLE [dbo].[EmploymentShiftChange] (
    [EmploymentShiftChangeID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]       INT              NOT NULL,
    [StartDate]               DATETIME         NOT NULL,
    [EndDate]                 DATETIME         NULL,
    [CurrentShiftTimeStart]   VARCHAR (8)      NULL,
    [CurrentShiftTimeEnd]     VARCHAR (8)      NULL,
    [NewShiftTimeStart]       VARCHAR (8)      NULL,
    [NewShiftTimeEnd]         VARCHAR (8)      NULL,
    [IsTemporary]             BIT              CONSTRAINT [DF_EmploymentShiftChange_IsTemporary] DEFAULT ((0)) NOT NULL,
    [TillDate]                DATETIME         NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         CONSTRAINT [DF_EmploymentShiftChange_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_EmploymentShiftChange_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentShiftChange] PRIMARY KEY CLUSTERED ([EmploymentShiftChangeID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentShiftChange_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

