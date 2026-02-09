CREATE PROCEDURE [Beta_usp_Get_AMOfferAcceptedLevelChecklist] 
/*
Author		: Shailesh Desai
Created On	: 07/10/2018
Description	: [Beta_usp_Get_AMOfferAcceptedLevelChecklist]
Parameters	: EXEC  [dbo].[Beta_usp_Get_AMOfferAcceptedLevelChecklist]				
*/

@CompanyID   TINYINT = 0,
@SelectionID INT     = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;		

		SELECT	
			AMOfferAcceptedLevelChecklistID
			,SelectionID
			,Offermade
			,OfferAcceptedtoclientviaemail
			,OADiscussedClient
			,OADiscussedJobDetail
			,OAVerifiedSkills
			,OAVerifiedEducation
			,OAVerifiedRate
			,OAVerifiedpositionstype
			,OAClientParticularaboutattendance
			,ISOAWhatExpectNext
			,ISOAConcierge
			,ISOAChildconcierge
			,CompanyID
		FROM AMOfferAcceptedLevelChecklist SC
		WHERE SC.SelectionID = @SelectionID;
             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

