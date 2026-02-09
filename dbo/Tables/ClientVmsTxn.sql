CREATE TABLE [dbo].[ClientVmsTxn] (
    [ClientVMSTxnID] INT           IDENTITY (1, 1) NOT NULL,
    [ClientID]       INT           NOT NULL,
    [ClientPortalID] INT           NOT NULL,
    [TextValue]      VARCHAR (200) NULL,
    [IsActive]       BIT           CONSTRAINT [DF_ClientVmsTxn_IsActive] DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK__ClientVm__1673841917B4A12A] PRIMARY KEY CLUSTERED ([ClientVMSTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientPortalMaster] FOREIGN KEY ([ClientPortalID]) REFERENCES [dbo].[ClientPortalMaster] ([ClientPortalID])
);


GO

