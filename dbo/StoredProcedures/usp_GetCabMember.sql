-- Author: Riyaz 
	-- Create date	:05-04-2016

CREATE PROCEDURE [dbo].[usp_GetCabMember]

as

begin
--SELECT 
--	UserID,RiskAnalysisID,IsApproved,IsDisApprove,IsTBD,IsNotPresent 
--	FROM CabApproveTxn cabAppTxn inner join UserMaster UM
	

select UserID,DisplayUserName,UserEmail from UserMaster with(nolock) 
where UserID in 
(
2,
8,
12,
347,
362,
1078
)
end

GO

