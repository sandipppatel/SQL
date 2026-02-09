CREATE PROCEDURE [USP_AI_Get_ARTIENewRequirementIDS]
--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Mar 06 2023
-- Description     : Insert into RequirementParserTXN table
-- Parameters      : EXEC [dbo].[USP_AI_Get_ARTIENewRequirementIDS] 
--==========================================================
-- Change History 
-- SR.No    Changed By        Date				Reason
--	1		Sandip Patel	2023-09-01			Commented second statement due to reduce requirements and fetch latest all requirements.
--	2		Sandip Patel	2023-11-24			Requirements should be in RequirementPArserTXN, Only Requirements after 21/11/2023 should be taken and Only Open Requirements
--==========================================================
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
			 
	;with Reqs as (
	SELECT RPT.RequirementID, (Select top 1 PriorityID from Selection S WITH(NOLOCK) Where S.RequirementID = RM.RequirementID) PriorityID
	FROM RequirementParserTXN AS RPT WITH(NOLOCK) INNER JOIN 
		RequirementMaster RM   WITH(NOLOCK) on RM.RequirementID = RPT.RequirementID
	WHERE RPT.RequirementID 
	NOT IN (SELECT [RequirementID] FROM ARTIETXN WITH(NOLOCK))
	AND cast(RM.CreatedDate as date) >= CAST('2023-11-21' as date)
	AND Exists(Select 1 from RequirementStatusTxn ST WITH(NOLOCK) WHERE ST.StatusID  in( 1 , 2, 13)
		and ST.RequirementID = RM.RequirementID)
	)
	Select RequirementID from  Reqs Order by PriorityID ASC

	--UNION 

	--SELECT RPT.RequirementID from RequirementParserTXN RPT WITH(NOLOCK) 
	--     INNER JOIN  ARTIETXN RT WITH(NOLOCK) on RT.RequirementID=RPT.RequirementID
	--      WHERE RT.RequirementID in (SELECT RequirementID from RequirementSkills WITH(NOLOCK) 
	--                                                                       where cast ((RT.TXNTime-RPT.TXNTime ) as float)*24.0 >=4) 

				
        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

