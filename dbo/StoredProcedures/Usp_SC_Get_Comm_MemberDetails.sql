
CREATE PROCEDURE [Usp_SC_Get_Comm_MemberDetails]

-- =============================================
-- Author		: Aravindhan
-- Create date	: 13-DEC-2022
-- Description	: Get all basic details of Community Member
-- EXEC command : EXEC [Usp_SC_Get_Comm_MemberDetails] 5551
-- =============================================	
@CommunityMemberID INT = 0

AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             

	  IF(@CommunityMemberID IS NOT NULL)
		BEGIN
			SELECT TOP 1 [CommunityMemberProfileID]		
			  ,[FirstName]
			  ,[LastName]   
			  ,[Location]     
			  ,[PhoneNo] AS PhoneNumber 
			  ,Email
			  ,[MiddleName]	   
			  ,[ProfessionalGoals]
			  ,[Hobbies]
			  ,CDM.CommunityDepartmentName 
			  ,CMD.CommunityDepartmentID AS DepartmentID
			  ,CC.CommunityClientName
			  ,CMJ.CommunityJobTitleName AS JobTitleText  
			   FROM [dbo].[CommunityMemberProfile] CMP
			   LEFT JOIN CommunityMemberConfiguration CMC WITH(NOLOCK)
					ON CMC.CommunityMemberID = CMP.CommunityMemberID
			   LEFT JOIN CommunityMemberMaster CMM WITH(NOLOCK)
					ON CMM.CommunityMemberID = CMP.CommunityMemberID
			   LEFT JOIN CommunityMemberDepartment CMD WITH(NOLOCK)
					ON CMD.CommunityMemberID = CMP.CommunityMemberID
			   LEFT JOIN CommunityMemberDepartment CMDT WITH(NOLOCK)
					ON CMDT.CommunityMemberID = CMP.CommunityMemberID
				LEFT JOIN CommunityDepartmentMaster CDM WITH(NOLOCK)
					ON CDM.CommunityDepartmentID = CMDT.CommunityDepartmentID
				LEFT JOIN CommunityMemberJobTitle CMJ WITH(NOLOCK)
					ON CMJ.CommunityMemberID = CMDT.CommunityMemberID
				INNER JOIN CommunityClientMemberTxn CCTxn WITH(NOLOCK)
					ON CCTxn.CommunityMemberID =  CMP.CommunityMemberID
				INNER JOIN CommunityClient CC WITH(NOLOCK)
					ON CC.CommunityClientID =  CCTxn.CommunityClientID
			   WHERE CMP.CommunityMemberID = @CommunityMemberID
	 	END

	 SET NOCOUNT OFF;
	 END TRY
	 BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	 END CATCH;
END;

GO

