CREATE TYPE [dbo].[TT_SC_Comm_GroupMemberReference] AS TABLE (
    [CommunityGroupMemberRefID]     INT           NULL,
    [CommunityGroupMemberRoleTxnID] INT           NOT NULL,
    [RefName]                       VARCHAR (100) NULL,
    [RefEmail]                      VARCHAR (150) NULL,
    [RefPhone]                      VARCHAR (20)  NULL,
    [IsActive]                      BIT           NOT NULL);


GO

