CREATE PROCEDURE [USP_AI_Get_RPNewRequirementIDS]

--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Mar 06 2023
-- Description     : Insert into RequirementParserTXN table
-- Parameters      : EXEC [dbo].[USP_AI_Get_RPNewRequirementIDS] 
--==========================================================
-- Change History 
-- SR.No    Changed By        Date              Reason
--1)     Sunil Jadhav      21 April 2023   Active Req. realeted chnages  
--2)	 Sandip Patel		11 Sept 2023	Commented Requireemnt status Condition.
--==========================================================
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
			 
	SELECT top 200 RM.RequirementID 
	FROM REQUIREMENTMASTER AS RM WITH(NOLOCK) 
	INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) on RM.RequirementID=RST.RequirementID
	WHERE --RST.StatusID = 1 AND 
	RM.RequirementID NOT IN (SELECT RequirementID FROM RequirementParserTXN WITH(NOLOCK))
	AND YEar(RM.CreatedDate) = YEar(Getdate())
	Order by RM.RequirementID  DESC

--UNION

--	SELECT RM.RequirementID 
--	FROM REQUIREMENTMASTER AS RM WITH(NOLOCK) 	   
--	 INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) on RM.RequirementID=RST.RequirementID
--	WHERE --RST.StatusID = 1 AND 
--	RM.RequirementID in (SELECT RequirementID from RequirementSkills WITH(NOLOCK) 
--	                                                                       where cast ((ModifiedDate-CreatedDate ) as float)*24.0 <=6.00 )
					
        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

