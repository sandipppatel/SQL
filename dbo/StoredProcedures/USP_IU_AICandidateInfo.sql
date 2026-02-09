
CREATE PROCEDURE [USP_IU_AICandidateInfo]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 23-06-2022
-- Description : Insert/update Candidate ResumeInfo for AI team 
-- =============================================
--DECLARE
--candidate info --
@CandidateID        INT          =0, 
@Name               VARCHAR (100) =Null,
@Email              VARCHAR (255) =NULL,
@phone              VARCHAR (15)  =Null,
--location info--
@Address           NVARCHAR (500) =Null,
@Street              VARCHAR (50) =Null,
@ZIPCode             VARCHAR(20)  =Null,
@City                VARCHAR (50) =Null,
@State               VARCHAR (50) =Null,
@Country             VARCHAR (50) =Null

AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

			IF NOT EXISTS (SELECT 1 FROM AICandidateMaster WITH (NOLOCK) WHERE Email = @Email or phone=@phone )
		            BEGIN 
		             INSERT INTO AICandidateMaster(
					                              CandidateID,
		                                           Name, 
		            							   Email,
		            							   phone
		                                           )
                                           VALUES (
										          @CandidateID,
		            					          @Name,   
		            							  @Email , 
		            							  @phone  
		            					           )
		            
		              END
           ELSE 
                IF  EXISTS (SELECT 1 FROM AICandidateMaster WITH (NOLOCK) WHERE Email = @Email or phone=@phone )
                  BEGIN 
	                     Update AICandidateMaster
                            set Name  =@Name,  
	  	          	         Email =@Email,
	  	          	         phone =@phone  
		           			 where CandidateID =@CandidateID
	             
	              	END
	

            IF NOT EXISTS (SELECT 1 FROM AIlocationMaster WITH (NOLOCK) WHERE CandidateID = @CandidateID)
	    BEGIN    
            INSERT INTO AIlocationMaster(
	                                 	 CandidateID, 
	                                 	 [Address] ,  
	                                 	 Street ,     
	                                 	 ZIPCode ,    
	                                 	 City     ,   
	                                 	 [State]   ,  
	                                 	 Country     
                                      )
	                           VALUES(
							          @CandidateID,
									  @Address ,   
									  @Street  ,   
									  @ZIPCode ,   
									  @City    ,   
									  @State    ,  
									  @Country    							   
							          )
	        END 

   ELSE 
         IF  EXISTS (SELECT 1 FROM AIlocationMaster WITH (NOLOCK) WHERE CandidateID = @CandidateID)
          BEGIN 
             UPDATE AIlocationMaster 
	          SET   
		           [Address]  = @Address ,  
		           Street     = @Street  ,     
		           ZIPCode    = @ZIPCode ,    
		           City       = @City    ,   
		           [State]    = @State    , 
		           Country     =@Country  
		      WHERE CandidateID= @CandidateID 

           END

			SELECT @CandidateID
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

