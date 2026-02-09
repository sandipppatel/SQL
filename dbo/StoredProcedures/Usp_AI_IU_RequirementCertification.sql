
CREATE PROCEDURE [Usp_AI_IU_RequirementCertification]
    -- =============================================
    -- Author       : Jeevanshu Dua.
    -- Create date    : 15 February 2022
    -- Description    : Requirement Certification to be stored in Table.
    -- Parameters    : Exec [dbo].[Usp_AI_IU_RequirementCertification]
    -- =============================================
--DECLARE 
    @RequirementID     INT           = 0,
    @Certificates      VARCHAR (MAX) = NULL,
    @UserID            INT           = 0
	
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
    --UPDATE RequirementCertification set FlagID= 0 WHERE requirementID=@RequirementID
    If NOT EXISTS (Select 1 from dbo.RequirementCertification WITH(NOLOCK) WHERE RequirementID= @RequirementID )
        BEGIN
        INSERT INTO RequirementCertification(
                                          RequirementID  ,   
                                          UserID,
										  ModifiedBy,
                                          Certificates,
                                          CreatedDate,
                                          FlagID
                                         )
                       VALUES (
                              @RequirementID ,   
                              @UserID,
							  @UserID,
                              @Certificates,
                              GetDate() , 
                              0       
                              ) 
        END
        BEGIN
                If EXISTS (Select 1 from dbo.RequirementCertification WITH(NOLOCK) WHERE RequirementID = @RequirementID )
                  BEGIN
                           UPDATE  dbo.RequirementCertification
                                  SET 
                                    Certificates = @Certificates,         
                                    UserID =       @UserID , 
									ModifiedBy   = @UserID,
                                    ModifiedDate = GetDate(),       
                                    FlagID = 1                                   
                          WHERE RequirementID = @RequirementID
                            END
                END    
 SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.Usperrorhandling
    END CATCH;
END

GO

