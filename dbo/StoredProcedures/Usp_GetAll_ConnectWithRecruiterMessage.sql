CREATE PROCEDURE [Usp_GetAll_ConnectWithRecruiterMessage]
/***********************************************************  
	Author		: Sunil Jadhav
	Created On	: 11/05/2022
	Description	:  fetch all candidate Connect With Recruiter Messages.
	             EXEC[Dbo].[Usp_GetAll_ConnectWithRecruiterMessage] 
*******************************************************************/
--DECLARE 
@CandidateID   INT           = 0, 
@RequirementID INT           = 0 
AS
     BEGIN
         BEGIN TRY

             SET NOCOUNT ON

			         SELECT MessageID,
			                CustomMessage,
			  	      	    CONVERT(VARCHAR(20),MSGDate , 107) MSGDate
                     FROM ConnectWithRecruiterMessage WITH (NOLOCK)
			         WHERE CandidateID=@CandidateID AND RequirementID=@RequirementID
					 ORDER BY MSGDate DESC

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

