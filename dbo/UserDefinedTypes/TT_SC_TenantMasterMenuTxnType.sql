CREATE TYPE [dbo].[TT_SC_TenantMasterMenuTxnType] AS TABLE (
    [ClientMenuId]       INT            NOT NULL,
    [TenantMasterId]     INT            NOT NULL,
    [CustomMenuName]     NVARCHAR (128) NULL,
    [ForEmployee]        BIT            NOT NULL,
    [ForGuest]           BIT            NOT NULL,
    [RenderEmployeeMenu] BIT            NOT NULL,
    [RenderGuestMenu]    BIT            NOT NULL,
    [TenantHeaderId]     INT            NULL);


GO

