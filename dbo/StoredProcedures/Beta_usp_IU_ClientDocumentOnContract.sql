  
  
CREATE PROCEDURE [Beta_usp_IU_ClientDocumentOnContract]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 25-Jan-16  
 -- Description : Insert or update ClientDocumentOnContract for individual   
 /*Parameters : Exec [Usp_IU_ClientDocumentOnContract]   
      Alter Proc On 12 may 2021 By Shailesh For Add IsClearance column in Table  
*/   
 -- =============================================  
 @ClientID INT=0  
 ,@CompanyID TINYINT=NULL  
 ,@Contracts  ClientContractTypeDocumentType READONLY  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
   --Move record to Healthwork Check only LinkServer Here--  
   --DECLARE @IsLinked BIT  
   -- ,@LinkedServerName NVARCHAR(100)    
   -- ,@DatabaseName NVARCHAR(100)  
   -- ,@TalentChannelID INT = 0  
   -- ,@query NVARCHAR(MAX)=''          
  
   --EXEC dbo.Usp_SC_LinkedServer_Existence    
   -- @TalentChannelID = @TalentChannelID,  
   -- @IsLinked = @IsLinked OUTPUT,    
   -- @LinkedServerName = @LinkedServerName OUTPUT,    
   -- @DatabaseName = @DatabaseName OUTPUT,    
   -- @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientDocumentOnContract';   
      
     ---=========================================     
  
  declare @tblContract table(RowID INT IDENTITY(1,1)  
    ,ContractTypeID INT  
    ,IsContract BIT  
    ,DocumentID INT  
    ,IsDocument BIT  
    ,IsOptional BIT  
    ,IsClearance BIT);  
  insert into @tblContract  
   select ContractTypeID,IsContract,DocumentID,IsDocument,IsOptional,IsClearance  
     From @Contracts      
    
  
 DECLARE @min INT=0  
 DECLARE @max INT=0  
  
 IF (@ClientID <> 0 AND @ClientID IS NOT NULL)  
  BEGIN  
   SELECT @min=MIN(RowID),@max=MAX(RowID) FROM @tblContract  
  
   WHILE(@min<=@max)  
    BEGIN  
       
       
  
     DECLARE @ContractTypeID INT=0  
     DECLARE @IsContract bit=0  
  
     DECLARE @DocumentID INT=0  
     DECLARE @IsDocument bit=0  
     DECLARE @IsOptional bit=0  
     DECLARE @IsClearance bit=0  
     --select from table value params  
     SELECT @ContractTypeID=ContractTypeID  
       ,@IsContract=IsContract  
       ,@DocumentID=DocumentID  
       ,@IsDocument=IsDocument  
       ,@IsOptional=IsOptional  
       ,@IsClearance=IsClearance  
       FROM @tblContract WHERE RowID=@min  
       
       DECLARE @ClientContractTypeDocumentID INT=0  
        SELECT @ClientContractTypeDocumentID=ClientContractTypeDocumentID  
           FROM ClientContractTypeDocument WITH (NOLOCK)  
            WHERE ContractTypeID= @ContractTypeID AND ClientID=@ClientID AND   
             CompanyID=@CompanyID  
         
  
  
  
        IF(@IsContract=1)  
        BEGIN   
         set @ClientContractTypeDocumentID=ISNULL(@ClientContractTypeDocumentID,0)  
         --insert with contract type map on client  
         IF(@ClientContractTypeDocumentID=0)  
          BEGIN  
           INSERT INTO [dbo].ClientContractTypeDocument (  
            ContractTypeID  
            ,ClientID  
            ,CompanyID  
            )  
           VALUES (  
            @ContractTypeID  
            ,@ClientID  
            ,@CompanyID  
            )  
           SET @ClientContractTypeDocumentID = IDENT_CURRENT('ClientContractTypeDocument')          
          END  
         IF(@ClientContractTypeDocumentID<>0)  
          BEGIN  
           DECLARE @ClientDocumentOnContractID INT=0  
           SELECT @ClientDocumentOnContractID=ClientDocumentOnContractID  
            FROM ClientDocumentOnContract WITH (NOLOCK)  
             WHERE ClientContractTypeDocumentID = @ClientContractTypeDocumentID  
              AND DocumentID=@DocumentID AND CompanyID=@CompanyID  
           IF (@IsDocument=1)  
            BEGIN  
             IF (@ClientDocumentOnContractID=0)  
              BEGIN  
               INSERT INTO [dbo].ClientDocumentOnContract (  
                ClientContractTypeDocumentID  
                ,DocumentID  
                ,IsOptional  
                ,CompanyID  
                ,IsClearance  
                )  
               VALUES (  
                @ClientContractTypeDocumentID  
                ,@DocumentID  
                ,@IsOptional  
                ,@CompanyID  
                ,@IsClearance  
                )          
              END  
             ELSE  
              BEGIN  
               UPDATE [dbo].ClientDocumentOnContract  
               SET ClientContractTypeDocumentID = @ClientContractTypeDocumentID  
                ,DocumentID = @DocumentID  
                ,IsOptional = @IsOptional  
                ,CompanyID=@CompanyID  
                ,IsClearance=@IsClearance  
               WHERE ClientDocumentOnContractID = @ClientDocumentOnContractID  
              END  
  
            END  
           ELSE  
            BEGIN  
             --delete document if is uncheck from false in UI  
             DELETE FROM ClientDocumentOnContract  
              WHERE ClientContractTypeDocumentID=@ClientContractTypeDocumentID  
              AND DocumentID=@DocumentID  
            END  
          END  
  
  
        END  
       ELSE  
        BEGIN  
         --delete all client contract and its documents  
         --first delete from child tbale   
         DELETE FROM ClientDocumentOnContract  
          WHERE ClientContractTypeDocumentID=@ClientContractTypeDocumentID  
         DELETE FROM ClientContractTypeDocument  
          WHERE ClientContractTypeDocumentID=@ClientContractTypeDocumentID               
        END  
  
  
        --move to healthworks database variable declaration---  
          
        --IF(ISNULL(@IsLinked,0)=1)  
        -- BEGIN          
        --  DECLARE @LinkID VARCHAR(36)=NULL  
        --   ,@ClientLinkID VARCHAR(36)=NULL  
        --   ,@ContractType VARCHAR(50)=NULL  
        --   ,@DocumentName VARCHAR(255)=NULL  
          
        --  SELECT @ClientLinkID=LinkID FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID          
        --  SELECT @DocumentName=DocumentName FROM DocumentMaster WITH(NOLOCK) WHERE DocumentID=@DocumentID  
        --  SELECT @ContractType=@ContractType FROM ContractTypeMaster WITH(NOLOCK) WHERE ContractTypeID=@ContractTypeID  
          
        --  SELECT @LinkID=LinkID FROM ClientContractTypeDocument WITH(NOLOCK) WHERE ClientContractTypeDocumentID=@ClientContractTypeDocumentID   
          
        --  IF(@LinkID IS NULL)  
        --   BEGIN  
        --    SET @LinkID=NEWID()  
        --    UPDATE ClientContractTypeDocument  SET LinkID=@LinkID WHERE ClientContractTypeDocumentID=@ClientContractTypeDocumentID   
        --   END  
  
        --  SET @query = '  
        --   EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_IU_ClientDocumentOnContract  
        --    @LinkID = @LinkID,  
        --    @ClientLinkID = @ClientLinkID,  
        --    @ContractType = @ContractType,  
        --    @DocumentName = @DocumentName,  
        --    @IsContract = @IsContract,  
        --    @IsDocument = @IsDocument,  
        --    @IsOptional = @IsOptional,  
        --    @IsClearance = @IsClearance'  
  
        --  -- Print the dynamic SQL  
        --  PRINT @query  
  
        --  -- Execute the dynamic SQL  
        --  EXEC sp_executesql @query, N'@LinkID VARCHAR(36), @ClientLinkID VARCHAR(36), @ContractType VARCHAR(50), @DocumentName VARCHAR(255), @IsContract BIT, @IsDocument BIT,@IsOptional BIT,@IsClearance BIT',  
        --   @LinkID , @ClientLinkID, @ContractType, @DocumentName, @IsContract , @IsDocument,@IsOptional,@IsClearance  
        -- END  
          
        --=================================  
  
     SET @min=@min+1  
    END  
  END  
      
  
  SELECT @ClientContractTypeDocumentID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

