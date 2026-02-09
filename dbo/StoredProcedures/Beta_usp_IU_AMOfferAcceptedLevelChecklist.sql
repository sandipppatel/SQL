CREATE PROCEDURE [Beta_usp_IU_AMOfferAcceptedLevelChecklist]
	
/*
Author		: Shailesh Desai
Created On	: 07/10/2018
Description	: [Beta_usp_IU_AMOfferAcceptedLevelChecklist]
Parameters	: EXEC  [dbo].[Beta_usp_IU_AMOfferAcceptedLevelChecklist]				
*/

@AMOfferAcceptedLevelChecklistID	INT=0
,@SelectionID	INT=0
,@Offermade	BIT=0
,@OfferAcceptedtoclientviaemail	BIT=0
,@OADiscussedClient	BIT=0
,@OADiscussedJobDetail	BIT=0
,@OAVerifiedSkills	BIT=0
,@OAVerifiedEducation	BIT=0
,@OAVerifiedRate	BIT=0
,@OAVerifiedpositionstype	BIT=0
,@OAClientParticularaboutattendance	BIT=0
,@ISOAWhatExpectNext INT = 0
,@ISOAConcierge	INT = 0
,@ISOAChildconcierge	INT = 0
,@CreatedBy	INT=0
,@CompanyID		TINYINT=0

AS
     BEGIN
         BEGIN TRY
            ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
            SET NOCOUNT ON;
			
			Declare @ID  INT = 0
            --BEGIN TRAN;
		     --==========================================================================         
            IF NOT EXISTS
            (
                 SELECT 1
                 FROM AMOfferAcceptedLevelChecklist WITH (NOLOCK)
                 WHERE SelectionID = @SelectionID
            )
                BEGIN  
                             INSERT INTO [dbo].[AMOfferAcceptedLevelChecklist]
                             (
								SelectionID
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
								,CreatedBy
								,CreateDate								
								,CompanyID
								)
                             VALUES
                             (
								@SelectionID
								,@Offermade
								,@OfferAcceptedtoclientviaemail
								,@OADiscussedClient
								,@OADiscussedJobDetail
								,@OAVerifiedSkills
								,@OAVerifiedEducation
								,@OAVerifiedRate
								,@OAVerifiedpositionstype
								,@OAClientParticularaboutattendance
								,@ISOAWhatExpectNext
								,@ISOAConcierge
								,@ISOAChildconcierge								
								,@CreatedBy
								,GETDATE()
								,@CompanyID
                             );
                             SET @ID = IDENT_CURRENT('AMOfferAcceptedLevelChecklist');
                END;
            ELSE
				BEGIN
                    
					UPDATE [dbo].[AMOfferAcceptedLevelChecklist]
						SET
								SelectionID = @SelectionID
								,Offermade = @Offermade
								,OfferAcceptedtoclientviaemail = @OfferAcceptedtoclientviaemail
								,OADiscussedClient = @OADiscussedClient
								,OADiscussedJobDetail = @OADiscussedJobDetail
								,OAVerifiedSkills = @OAVerifiedSkills
								,OAVerifiedEducation = @OAVerifiedEducation
								,OAVerifiedRate = @OAVerifiedRate
								,OAVerifiedpositionstype = @OAVerifiedpositionstype
								,OAClientParticularaboutattendance = @OAClientParticularaboutattendance
								,ISOAWhatExpectNext = @ISOAWhatExpectNext
								,ISOAConcierge = @ISOAConcierge
								,ISOAChildconcierge = @ISOAChildconcierge
								,ModifiedBy = @CreatedBy
								,ModifiedDate = GETDATE()
								,CompanyID	= @CompanyID																										
					WHERE SelectionID = @SelectionID;
				END
            
		Select @ID;

         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             --ROLLBACK TRAN;
         END CATCH;
     END;

GO

